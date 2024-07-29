/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package collections

/**
 * @file
 *
 * Operation of stack data structure.
 */
from std import collection.*

/*
 * This class Stack
 * @author
 * @since 0.28.4
 */
public class StackIterator<T> <: Iterator<T> {
    private var myPosition: Int64 = -1
    private let myData: ArrayList<T>

    /*
     * The Function is init constructor
     *
     * @param data Initialization data
     *
     * @since 0.28.4
     */
    public init(data: ArrayList<T>) {
        myData = data
    }

    /*
     * Gets the value of the next index
     *
     * @return Option<T> Return value
     * @since 0.28.4
     */
    public func next(): Option<T> {
        myPosition++
        return myData.get(myPosition)
    }

    /*
     * Stack iterator
     *
     * @return The return type of Iterator<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        return this
    }
}

/**
 * The class is Stack<T> inherited from Collection<T>
 * @author
 * @since 0.28.4
 */
public class Stack<T> <: Collection<T> {
    private var mySize: Int64 = 0
    private var myStack: ArrayList<T>
    let defaultCapacity: Int64 = 16

    /**
     * Stack initialization constructor
     *
     * @since 0.28.4
     */
    public init() {
        myStack = ArrayList<T>(defaultCapacity)
        mySize = 0
    }

    /**
     * Stack initialization constructor
     *
     * @param elements Initialization datas
     *
     * @since 0.28.4
     */
    public init(elements: Collection<T>) {
        myStack = ArrayList<T>(elements)
        mySize = elements.size
    }

    /**
     * Stack initialization constructor
     *
     * @param size Initialization datas size
     * @param elements Initialization datas
     *
     * @since 0.28.4
     */
    public init(size: Int64, initElement: (Int64) -> T) {
        myStack = ArrayList<T>(size, initElement)
        mySize = size
    }

    /**
     * Stack size
     *
     * @return Int64 Return stack value
     * @since 0.28.4
     */
    public override prop size: Int64 {
        get() {
            mySize
        }
    }

    /**
     * Judge whether the stack is empty
     *
     * @return Bool The return type of Bool
     * @since 0.28.4
     */
    public func isEmpty(): Bool {
        mySize == 0
    }

    /**
     * Get the top element of stack
     *
     *
     * @return Option<T> Return value
     * @since 0.28.4
     */
    public func peek(): Option<T> {
        myStack.get(mySize - 1)
    }

    /**
     * Remove last element
     *
     * @return Option<T> Return Remove element
     * @since 0.28.4
     */
    public func pop(): Option<T> {
        let ret = myStack.get(mySize - 1)
        myStack.remove(mySize - 1)
        mySize--
        ret
    }

    /**
     * Add an element to the end of the stack
     *
     * @param element Add element
     *
     * @return The return type of Unit
     * @since 0.28.4
     */
    public func push(element: T): Unit {
        myStack.insert(mySize, element)
        mySize++
    }

    /**
     * Clone stack
     *
     * @return Stack<T> The return type of Stack<T>
     * @since 0.28.4
     */
    public func clone(): Stack<T> {
        return Stack<T>(this)
    }

    /**
     * Stack iterator
     *
     * @return Iterator<T> Return Stack<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        return StackIterator<T>(this.myStack)
    }
}
