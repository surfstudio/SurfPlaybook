//
//  UITableView.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 19.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

extension UITableView {

    // MARK: - Methods

    func registerNib(_ cellType: UITableViewCell.Type) {
        registerNib(cellType, bundle: Bundle.shared(for: cellType.self))
    }

    func registerNib(_ cellType: UITableViewCell.Type, bundle: Bundle) {
        self.register(UINib(nibName: cellType.className,
                            bundle: bundle),
                      forCellReuseIdentifier: cellType.className)
    }

    func dequeueReusableCell<Cell: UITableViewCell>(_ type: Cell.Type = Cell.self, indexPath: IndexPath) -> Cell? {
        return dequeueReusableCell(withIdentifier: Cell.identifier(), for: indexPath) as? Cell
    }

}
